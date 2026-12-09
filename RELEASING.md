# A check list of things to be done before a release.

* Verify the NOTICE copyright has the correct year in place.

* Ensure you have an empty just checked out folder out of git. Optionally you could apply git clean:
```bash
git clean -xdf
```
* Compile and test the native binaries by using the docker images.

You will of course need docker installed and running for this:
```bash
./scripts/docker-build-test-64.sh
./scripts/docker-build-test-32.sh
```

* Build the release locally: mvn clean install -Prelease

## Key to Sign the Release

If you don't have a key to sign the release artifacts you can generate one using this command:

```
gpg --gen-key
```

Ensure that your key is listed at https://dist.apache.org/repos/dist/release/artemis/KEYS.
If not, generate the key information, e.g.:

```
gpg --list-sigs username@apache.org > /tmp/key; gpg --armor --export username@apache.org >> /tmp/key
```

Then send the key information in `/tmp/key` to `private@artemis.apache.org` so it can be added.

Add your key id (available via `gpg --fingerprint <key>`) to the `OpenPGP Public Key Primary Fingerprint` field at 
https://id.apache.org/. Note: this is just the key id, not the whole fingerprint.

## Checking out a new empty git repository

Before starting make sure you clone a brand new git as follows as the release plugin will use the upstream for pushing the tags:

```sh
git clone https://github.com/apache/artemis-native.git
cd artemis-native
git remote add upstream https://gitbox.apache.org/repos/asf/artemis-native.git
```

If your git `user.email` and/or `user.name` are not set globally then you'll need to set these on the newly clone 
repository as they will be used during the release process to make commits to the upstream repository, e.g.:

```
git config user.email "username@apache.org"
git config user.name "FirstName LastName"
```

This should be the same `user.email` and `user.name` you use on your main repository.

## Running the release

You will have to use this following maven command to perform the release:

```sh
mvn clean release:prepare -DautoVersionSubmodules=true -Prelease -Pdocker
```

You could optionally set `pushChanges=false` so the version commit and tag won't be pushed upstream (you would have to do it yourself):

```sh
mvn clean release:prepare -DautoVersionSubmodules=true -DpushChanges=false -Prelease -Pdocker
```

When prompted make sure the next is a major release. Example:

```
What is the release version for "Apache Artemis Native"? (artemis-native) 3.0.0: 
What is the SCM release tag or label for "Apache Artemis Native"? (artemis-native) artemis-native-3.0.0: 3.0.0
What is the new development version for "Apache Artemis Native"? (artemis-native) 3.0.1-SNAPSHOT: 3.1.0-SNAPSHOT
```

Otherwise snapshots will be created at 3.0.1 and forgotten. (Unless we ever release 3.0.1 on that example).

For more information look at the prepare plugin:

- https://maven.apache.org/maven-release/maven-release-plugin/prepare-mojo.html#pushChanges

If you set `pushChanges=false` then you will have to push the changes manually.  The first command is to push the commits
which are for changing the `<version>` in the pom.xml files, and the second push is for the tag, e.g.:

```sh
git push upstream
git push upstream <version>
```

## Uploading to nexus

Ensure that your environment is ready to deploy to the ASF Nexus repository as described at https://infra.apache.org/publishing-maven-artifacts.html

Before starting the upload copy the `release.properties` that is generated during the release at the root of the project.
You could need it later if the upload fails.

To upload it to nexus, perform this command:

```sh
mvn release:perform -Prelease -Pdocker
```

Note: this can take quite awhile depending on the speed of your Internet connection.


### Resuming release upload

If something happened during the release upload to nexus, you may need to eventually redo the upload.
Remove the incomplete repository using the "Drop" button on https://repository.apache.org/#stagingRepositories.

There is a release.properties file that is generated at the root of the project during the release. In case you want to upload a previously tagged release, add this file as follows:

- release.properties
```
scm.url=scm:git:https://github.com/apache/artemis-native.git
scm.tag=1.4.0
```

## Close the Staging Repository

Give the staging repository contents a quick inspection using the content navigation area at
https://repository.apache.org/#stagingRepositories.
If everything looks good close the staging repo using the "Close" button on ASF Nexus, locking it from further modification and exposing its contents at a staging URL to allow testing.
Set a description such as "artemis-native-<version> (RC1)" while closing.

Note the staging repo URL, of form `https://repository.apache.org/content/repositories/orgapacheartemis-<repo-id>`

## Maven central distribution

Artemis Native is a component deployed on maven. Both source code and binaries are distributed through maven central and will be consumed from maven.

```bash
svn add <version>
svn commit
```

## Send Vote Email

Once all the artifacts are staged send an email to `dev@artemis.apache.org`.
It should have a subject like:

```
[VOTE] Artemis Native <version>
```

Here is an example for the body of the message.
Be sure to identify the approximate date that the vote will end which should be *three business days* from when this email is sent.

```
I would like to propose an Artemis Native <version> release.

* Maven staging repository:
https://repository.apache.org/content/repositories/orgapacheartemis-<repoID>

* Source release:
https://dist.apache.org/repos/dist/dev/artemis/artemis-native/<release>

* Release notes:
<link from JIRA for the release notes>

It is tagged in the source repo as <version>.

This vote will stay open until at least <3-business-days-from-now>.

[ ] +1 approve this release
[ ] +0 no opinion
[ ] -1 disapprove (and reason why)

Here's my +1
```

## Send Result Email

Rules for the Apache voting process are stipulated at https://www.apache.org/foundation/voting.html.

Assuming the vote is successful send an email to `dev@artemis.apache.org` with a subject like:

```
[RESULT] [VOTE] Artemis Native <version>
```

Here is an example for the body of the message:

```
The vote passed with N votes, N binding and N non-binding.

The following votes were received:

Binding:
+1 John Doe
+1 Jane Doe
+1 Bill Smith

Non Binding:
+1 Mike Williams

Thank you to everyone who contributed and took the time to review the release candidates and vote.

I will add the files to the dist release repo and release the Maven staging repo.

Regards
```

## Promote Artifacts

After a successful vote, release the Maven staging repo on nexus using the "Release" button on
https://repository.apache.org/#stagingRepositories.

Then promote the dist _dev_ area files to the dist _release_ area to allow them to mirror:

NOTE: This can only be done by a PMC member.

Once the release is available send an email to `announce@apache.org`, `users@artemis.apache.org` & `dev@artemis.apache.org` with a subject like:

```
[ANNOUNCE] Artemis Native <version> Released
```

Here is an example for the body of the message:

```
I'm pleased to announce the release of Artemis Native <version>.

This release includes:

- Summary of changes

Many thanks to all those who contributed to this release!
```

## Update Apache Release Data

Update the release information in https://reporter.apache.org/addrelease.html?artemis.
This information will be used in the quarterly reports submitted to the Apache Board.

## Apache Guide

For more information consult the apache guide at this address:

* https://www.apache.org/dev/publishing-maven-artifacts.html
